require "test_helper"

class GroupsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get groups_url
    assert_response :success
  end

  test "should get show" do
    get group_url(groups(:one))
    assert_response :success
  end

  test "グループ作成者は編集画面を開けること" do
    user = users(:two)

    post session_path, params: {
      email_address: user.email_address,
      password: "password"
    }

    get edit_group_path(groups(:one))

    assert_response :success
  end

  test "管理者はほかの人が作成したグループも編集できること" do
    user = users(:one)

    post session_path, params: {
      email_address: user.email_address,
      password: "password"
    }

    get edit_group_path(groups(:two))

    assert_response :success
  end

  test "別の一般会員はグループを編集できないこと" do
    user = users(:two)

    post session_path, params: {
      email_address: user.email_address,
      password: "password"
    }

    get edit_group_path(groups(:two))

    assert_redirected_to group_path(groups(:two))
  end

  test "ログインしていない人はグループを編集できないこと" do
    get edit_group_path(groups(:one))

    assert_redirected_to new_session_path
  end

  test "グループ作成者はグループ情報を更新できること" do
    user = users(:two)
    group = groups(:one)

    post session_path, params: {
      email_address: user.email_address,
      password: "password"
    }

    patch group_path(group), params: {
      group: {
        name: "更新後の小型犬グループ",
        description: "更新後の説明"
      }
    }

    assert_redirected_to group_path(group)
    assert_equal "更新後の小型犬グループ", group.reload.name
    assert_equal "更新後の説明", group.description
  end

  test "管理者はほかの人が作成したグループ情報を更新できること" do
    user = users(:one)
    group = groups(:two)

    post session_path, params: {
      email_address: user.email_address,
      password: "password"
    }

    patch group_path(group), params: {
      group: {
        name: "管理者による更新",
        description: "管理者が説明を変更しました"
      }
    }

    assert_redirected_to group_path(group)
    assert_equal "管理者による更新", group.reload.name
    assert_equal "管理者が説明を変更しました", group.description
  end
end
